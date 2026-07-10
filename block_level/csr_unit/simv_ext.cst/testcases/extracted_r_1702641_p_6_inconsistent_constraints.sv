class c_1702641_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702641_6;
    c_1702641_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xxxz10xxx0xz11zx110zx0zxxxzxz1zzxzxzzxxzxzzzxxzzzzzxzzxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
