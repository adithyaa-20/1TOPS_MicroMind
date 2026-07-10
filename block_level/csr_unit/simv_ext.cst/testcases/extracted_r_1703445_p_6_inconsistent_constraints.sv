class c_1703445_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703445_6;
    c_1703445_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10zx1xzz0x0xz1x1000001x0x000x0zzzxzzxxxzxxxzzzxzxxxxzzxzzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
