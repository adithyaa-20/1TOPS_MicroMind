class c_1701393_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701393_6;
    c_1701393_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx1zz10x0x001x1zzz11x11zxzz11xzzxxxzxzzzzxxxxzxzzxzxxxzzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
