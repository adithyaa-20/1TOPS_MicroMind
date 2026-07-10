class c_1702580_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702580_6;
    c_1702580_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11010z0zz1x1zzzz0xx111x10z11x0xzxxxxxxxxxzxzxxxzzzxzxzxxxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
