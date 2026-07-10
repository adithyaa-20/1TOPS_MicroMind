class c_1702881_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702881_6;
    c_1702881_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z111111z0x0x0z10x1zxx11x0zz0zxxzzxzxxzzzxxxxzxxxzxxxxzzxzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
