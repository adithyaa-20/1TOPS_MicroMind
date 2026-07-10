class c_1705038_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705038_6;
    c_1705038_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0000zxx1x0z001x0zzzzzzz011xz1x0xzxzzxzzzxzzxxxxxxxzxzzzzxxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
