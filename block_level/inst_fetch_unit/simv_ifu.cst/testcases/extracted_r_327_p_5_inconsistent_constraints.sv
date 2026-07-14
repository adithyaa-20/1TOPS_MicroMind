class c_327_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_327_5;
    c_327_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xzxz1z0zx1zxz110z1zx100zx1000zxxxxzxzxxxzzxzzxxzzzxzzxzxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
