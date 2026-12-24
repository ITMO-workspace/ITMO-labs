package web.controller;

import jakarta.servlet.http.HttpServletResponse;
import web.exceptions.InvalidEntryException;
import web.service.PointService;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class PointController {
    private final PointService service;

    public PointController(PointService service) {
        this.service = service;
    }

    @GetMapping("/")
    public String home(Model model) {
        model.addAttribute("results", service.getResults());
        return "index";
    }

    @GetMapping("/check")
    public String check(@RequestParam("x") String x,
                        @RequestParam("y") String y,
                        @RequestParam("r") String r,
                        Model model, 
                        HttpServletResponse response) {
        try {
            service.check(x, y, r);
        } catch (InvalidEntryException e) {
            return redirectError(e.getMessage(), model, response);
        }
        return "redirect:/";
    }

    private String redirectError(String message, Model model, HttpServletResponse response) {
        System.err.println(message);
        response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        model.addAttribute("error", message);
        return home(model);
    }

    @GetMapping("/statistics")
    public String statistics(Model model) {
        var statistics = service.getStatistics();
        model.addAttribute("total", statistics.total());
        model.addAttribute("hits", statistics.hits());
        model.addAttribute("misses", statistics.total() - statistics.hits());
        model.addAttribute("lastClearedAt", statistics.lastClearedAt());
        return "statistics";
    }

    @PostMapping("/clear")
    public String clear() {
        service.clear();
        return "redirect:/statistics";
    }
}