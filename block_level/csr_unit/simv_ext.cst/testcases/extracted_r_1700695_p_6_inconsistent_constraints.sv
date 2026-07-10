class c_1700695_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700695_6;
    c_1700695_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxzxx100zx10z101x1z0z11z0zzxz11zzzxxzxzxxzxzzxzxzzzxxxxxxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
