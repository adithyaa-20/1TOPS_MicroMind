class c_1701078_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701078_6;
    c_1701078_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1000z1zxxxzx0z01zx0zz1zx01zx0z1zxxxxzzxxxzzxzzxxzxzxzzzxzzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
