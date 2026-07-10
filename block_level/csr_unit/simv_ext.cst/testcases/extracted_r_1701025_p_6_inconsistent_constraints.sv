class c_1701025_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701025_6;
    c_1701025_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x000z100000zxz1z010xx0xx001x11zzxxxzzzzzxzxzzzxzxzxxxzxzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
