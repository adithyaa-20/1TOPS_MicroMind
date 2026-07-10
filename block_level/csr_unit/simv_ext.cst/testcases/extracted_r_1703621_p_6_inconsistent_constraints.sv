class c_1703621_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703621_6;
    c_1703621_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1x1xz0zzz1zx1z0001zx0z0z0x01z1xxzzzzzxxxxzzzzxxzzzzxxxxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
