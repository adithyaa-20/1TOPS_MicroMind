class c_1704648_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704648_6;
    c_1704648_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11x10xx11xz110x1010xz111x11zzzxxzzxzxxxxxxxzxxzzzzzzxzxxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
