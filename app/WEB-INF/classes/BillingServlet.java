import java.io.*;
import javax.servlet.*;
import javax.servlet.http.*;

public class BillingServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Read form data
        String item = request.getParameter("item");
        int price = Integer.parseInt(request.getParameter("price"));
        int qty = Integer.parseInt(request.getParameter("qty"));

        int total = price * qty;

        // Prepare response
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();

        out.println("<html><body style='font-family:Arial;'>");
        out.println("<h2>🧾 Bill Generated</h2>");
        out.println("<p>Item: " + item + "</p>");
        out.println("<p>Price: " + price + "</p>");
        out.println("<p>Quantity: " + qty + "</p>");
        out.println("<h3>Total Amount: Rs. " + total + "</h3>");
        out.println("<a href='/'>⬅ Back</a>");
        out.println("</body></html>");
    }
}

