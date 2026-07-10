class c_1705140_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705140_6;
    c_1705140_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx00zz001z0xz11xzzx0001x1x10zz0zzzxxxzzzzxzxzzzxzzzxzzzxzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
