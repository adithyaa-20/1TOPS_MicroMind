class c_1702815_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702815_6;
    c_1702815_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x010z1xz00000xxzzxz011zxz1110xzzxzxzzzxxxzzxzxzzxzzzzzxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
