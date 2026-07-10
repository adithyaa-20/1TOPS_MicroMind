class c_1702072_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702072_6;
    c_1702072_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxx10z1z011zz01x0100x100zz0z01xxxzxzxzzzxzxxxxzzzxxxxxxxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
