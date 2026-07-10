class c_1701566_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701566_6;
    c_1701566_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz1x0z001z011x011x1z0x0011z0xz1zzxxxzxzzxzxzxzzxxzzxzxxzxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
