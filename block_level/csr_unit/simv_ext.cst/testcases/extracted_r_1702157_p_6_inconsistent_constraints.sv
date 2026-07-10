class c_1702157_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702157_6;
    c_1702157_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzx11zzz0xz0xzzz1z0x1111zzz1zz0zzzzzxzzzzxzxxzxzxzzzzxxzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
