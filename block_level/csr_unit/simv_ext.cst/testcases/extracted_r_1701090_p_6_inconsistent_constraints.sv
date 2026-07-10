class c_1701090_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701090_6;
    c_1701090_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00001010x011x110110xz110xzx0010xzzxxxzxxzxzzzxxzzzxzzxxxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
