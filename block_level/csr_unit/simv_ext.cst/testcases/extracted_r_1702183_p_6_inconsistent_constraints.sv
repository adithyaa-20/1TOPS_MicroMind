class c_1702183_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702183_6;
    c_1702183_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz01z0zx1xxx011zx0111xx0x01z01zxxxxzzzzxzzzxzzxzzxzxzxzxzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
