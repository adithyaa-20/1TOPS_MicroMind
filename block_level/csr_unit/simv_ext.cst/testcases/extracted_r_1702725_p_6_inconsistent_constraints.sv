class c_1702725_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702725_6;
    c_1702725_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11zx001xx01xz01xx110xz000xzx0x1zxxxxzxzzzxzzxxzzzzzxxxzxzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
