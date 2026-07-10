class c_1705023_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705023_6;
    c_1705023_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0xz1010xxxx0xx11zx00x111xzz001zxzxzxzxxxzxxxzxxzzzxxxxxzzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
