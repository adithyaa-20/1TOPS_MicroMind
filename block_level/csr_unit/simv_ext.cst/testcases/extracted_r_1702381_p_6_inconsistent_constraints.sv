class c_1702381_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702381_6;
    c_1702381_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z0x0xz0010xx11x011x0x110z0x1zxxzxzxzxzxzxxzxxzzxzxzxzzxxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
