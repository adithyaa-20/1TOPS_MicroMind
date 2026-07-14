class c_170_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_170_6;
    c_170_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx0zxz0zz1x0z00xxxz1zxxxxz1z10zxxzxxxxzzxzzzzzzxxzzxxzxzzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
