class c_1700247_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700247_6;
    c_1700247_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x110z11z1z010x0xz10zzzx100z1xxzxxzxxxxxxxzzxzzzxzxzxxxzxxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
