class c_1701968_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701968_6;
    c_1701968_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz11zzxz0z1zxzzx111xz0zzzzzzx01xxxxxxzxxxxxzxxzxzzzxzxzxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
