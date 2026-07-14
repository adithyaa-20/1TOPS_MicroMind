class c_400_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_400_5;
    c_400_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01xxzx1xxx1zz00z10z0zz1zxx1xxzzxxxzxzzzzzzxzzxxxxzzzxxxxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
