class c_1701328_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701328_6;
    c_1701328_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxzx0010z0z0xzx001z0x011xx110zxxzzzxzzxzzzxxzxzxxzxxzzzzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
