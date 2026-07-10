class c_1704042_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704042_6;
    c_1704042_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx0010100z11x00x11xz1x0zzzzx01xzzzzxxzxzzzxxxxzxzxzzzxzxxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
