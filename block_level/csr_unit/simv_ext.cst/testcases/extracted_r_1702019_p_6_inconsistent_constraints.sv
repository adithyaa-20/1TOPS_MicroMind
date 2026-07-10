class c_1702019_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702019_6;
    c_1702019_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z01z0zx0zzxxz1x1zx000zx0zzz1zzzxzxxxxxzxxxxzzzxzzzzzzzzxxxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
