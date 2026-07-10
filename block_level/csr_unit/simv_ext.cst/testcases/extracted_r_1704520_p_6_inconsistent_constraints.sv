class c_1704520_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704520_6;
    c_1704520_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z1x01z001xz1zz0010101z0zx1z1xxxxxxxxxxxzzxxxzxxzzxzzxxxzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
