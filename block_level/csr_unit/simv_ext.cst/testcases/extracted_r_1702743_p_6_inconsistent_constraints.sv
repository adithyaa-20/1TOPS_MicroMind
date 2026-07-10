class c_1702743_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702743_6;
    c_1702743_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x01z0z1xz0x1x10z0001xx010xxxz1zxzzxzzxzzzxzxzxzzzxzxzxxzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
