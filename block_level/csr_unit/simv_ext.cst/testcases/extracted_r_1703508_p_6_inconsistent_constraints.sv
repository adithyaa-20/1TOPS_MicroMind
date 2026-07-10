class c_1703508_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703508_6;
    c_1703508_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xzx1x1z001x0x0xzzz1z10010zxzx11zxzzzxxxzxzzxxxzxxxxxxzzzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
