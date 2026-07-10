class c_1705091_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705091_6;
    c_1705091_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x001zzzzxz0x0zzxz01z0zx0zx010z1zxxxzzzzxzxzzzzzzzxzxxxxxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
