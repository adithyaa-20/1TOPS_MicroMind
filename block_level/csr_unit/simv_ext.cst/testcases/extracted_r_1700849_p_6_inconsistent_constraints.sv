class c_1700849_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700849_6;
    c_1700849_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0zzxx0x000zxz11zz1xz10x0xz0zzzxzzzzzzzzxzzxxxzzxzxxxzxxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
