class c_1700313_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700313_6;
    c_1700313_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0zz1x0010zxx0z1xxzxxzxzx0x0zxzxzxzzxxzzxxxzxzxxzxzzzzxxzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
