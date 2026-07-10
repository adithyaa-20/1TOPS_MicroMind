class c_1701527_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701527_6;
    c_1701527_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x0xz1z1z1zxz10zx1xz01011010z00xxxxzzxzzzzzxzxzxzxxxzxzzzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
