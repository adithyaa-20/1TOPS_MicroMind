class c_1703884_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703884_6;
    c_1703884_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x011z0xzxxx0x01xz1xx01xx111xz1z1zxxxxxzxzxxxxxxxzzzzxxxzxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
