class c_1702727_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702727_6;
    c_1702727_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x011z1110xzxz1zz0xx1z110x0xzx1zxxxxxxzzxxxzxxxxzzxzxxzzzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
