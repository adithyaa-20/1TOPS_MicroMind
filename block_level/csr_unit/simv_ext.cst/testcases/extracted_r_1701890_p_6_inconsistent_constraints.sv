class c_1701890_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701890_6;
    c_1701890_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z0011xz0xzzx0x11xz0z111z0xxxx1xzzxzxxzxzzxxxxxxzzxzxzxzxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
