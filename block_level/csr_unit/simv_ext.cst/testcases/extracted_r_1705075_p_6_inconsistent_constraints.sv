class c_1705075_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705075_6;
    c_1705075_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011x00xz1zx1xzxx0011x1110xzx1x0zxzxxzzzxzxzxxzxxxzzzxzxxxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
