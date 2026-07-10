class c_1704072_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704072_6;
    c_1704072_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0xz1z0zxzz0xx0x0000x11zzx001z1zxxxzzzxzxxzzxxzxzxzxzxzxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
