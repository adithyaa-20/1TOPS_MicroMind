class c_1701778_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701778_6;
    c_1701778_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z11100x1z011xz1x1xxxz0zxz00x010zxxxxzxxxxzxxzzzxzzzzzxxxzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
