class c_1705076_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705076_6;
    c_1705076_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x010x0zxz1xx001010xxzzxzz00x100zxxxzzzxzzxxzzzzzzxzxxzxxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
