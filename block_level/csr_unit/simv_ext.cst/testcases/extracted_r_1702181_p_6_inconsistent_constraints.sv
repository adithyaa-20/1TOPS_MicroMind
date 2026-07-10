class c_1702181_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702181_6;
    c_1702181_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xz1x001z1z00zxzxx0xxx0000x1z01xzxxzxzzzxzzxxzxzxxxzzxxxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
