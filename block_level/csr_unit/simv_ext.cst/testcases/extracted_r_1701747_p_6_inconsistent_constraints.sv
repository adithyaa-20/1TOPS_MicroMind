class c_1701747_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701747_6;
    c_1701747_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz11xxx0z0z1z0zx101x111z0xz1zz0zzzzxxxxzzzxzxzzzxzxzzzxzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
