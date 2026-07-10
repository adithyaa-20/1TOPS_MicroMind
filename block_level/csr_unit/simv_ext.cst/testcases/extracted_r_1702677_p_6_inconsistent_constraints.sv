class c_1702677_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702677_6;
    c_1702677_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1100z1x1xx0x0zxxzxzzz01xzxx0000zzxxxzzxxxzzxzxxxzxzzzxzzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
