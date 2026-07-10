class c_1700843_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700843_6;
    c_1700843_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxxzzx011x11x00z1x0x1xzzzz100zxzzxzxxzzxxzxzxxzxzxzzxxzxzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
