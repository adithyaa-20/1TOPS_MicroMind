class c_1703869_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703869_6;
    c_1703869_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1zzzz0zx0111x01xz11xz1zxz0z010zxzzzxxzxzzxxxxxxxzzxxxxxzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
